import os
import re
import pandas as pd


class MatlabDependencyAnalyzer:

    def __init__(self, project_folder):

        self.project_folder = os.path.abspath(project_folder)

        self.visited = set()
        self.edges = []
        self.edge_set = set()

        # -------------------------------------------------
        # Index all .m files in the project
        # -------------------------------------------------

        self.file_index = {}

        for root, _, files in os.walk(self.project_folder):

            for file in files:

                if file.lower().endswith(".m"):

                    name = os.path.splitext(file)[0]

                    self.file_index[name] = os.path.join(
                        root,
                        file
                    )


    # =====================================================
    # Main analysis
    # =====================================================

    def analyse(self, top_file):

        # Reset analysis
        self.visited = set()
        self.edges = []
        self.edge_set = set()

        # Scan from top shell
        self._scan(top_file, depth=0)

        # -------------------------------------------------
        # Dependency table
        # -------------------------------------------------

        dependencies = pd.DataFrame(self.edges)

        if not dependencies.empty:

            dependencies.sort_values(
                ["Depth", "Caller", "Callee"],
                inplace=True
            )

            dependencies.reset_index(
                drop=True,
                inplace=True
            )

        # -------------------------------------------------
        # Function catalogue
        # -------------------------------------------------

        function_table = self._build_function_table()

        return dependencies, function_table


    # =====================================================
    # Recursive scan
    # =====================================================

    def _scan(self, filename, depth):

        filename = os.path.abspath(filename)

        if filename in self.visited:
            return

        self.visited.add(filename)

        caller = os.path.splitext(
            os.path.basename(filename)
        )[0]

        calls = self.find_calls(filename)

        for callee in calls:

            # Only include functions belonging
            # to this project
            callee_file = self.file_index.get(callee)

            if callee_file is None:
                continue

            # -------------------------------------------------
            # Prevent duplicate Caller -> Callee relationships
            # -------------------------------------------------

            edge = (caller, callee)

            if edge not in self.edge_set:

                self.edge_set.add(edge)

                info = self.file_info(callee_file)

                self.edges.append(
                    {
                        "Caller": caller,
                        "Callee": callee,
                        "Depth": depth + 1,
                        "File": callee_file,
                        "Relative path":
                            os.path.relpath(
                                callee_file,
                                self.project_folder
                            ),
                        "Lines": info["lines"],
                        "Function type": info["type"],
                        "Python status": "Not started"
                    }
                )

            # Continue down the dependency tree
            self._scan(
                callee_file,
                depth + 1
            )


    # =====================================================
    # Find possible MATLAB function calls
    # =====================================================

    def find_calls(self, filename):

        with open(
            filename,
            "r",
            encoding="utf-8",
            errors="ignore"
        ) as f:

            text = f.read()

        # Remove MATLAB comments
        text = re.sub(
            r"%.*",
            "",
            text
        )

        # Find words followed by (
        calls = re.findall(
            r"\b([A-Za-z]\w*)\s*\(",
            text
        )

        matlab_keywords = {
            "if",
            "for",
            "while",
            "switch",
            "case",
            "otherwise",
            "function",
            "end",
            "try",
            "catch",
            "parfor",
            "spmd"
        }

        return sorted(
            set(calls) - matlab_keywords
        )


    # =====================================================
    # Information about a MATLAB file
    # =====================================================

    def file_info(self, filename):

        with open(
            filename,
            "r",
            encoding="utf-8",
            errors="ignore"
        ) as f:

            lines = f.readlines()

        # Non-empty, non-comment lines
        executable_lines = [
            line
            for line in lines
            if line.strip()
            and not line.strip().startswith("%")
        ]

        text = "".join(lines)

        if re.search(
            r"\bclassdef\b",
            text
        ):
            function_type = "class"

        elif re.search(
            r"\bfunction\b",
            text
        ):
            function_type = "function"

        else:
            function_type = "script"

        return {
            "lines": len(executable_lines),
            "type": function_type
        }


    # =====================================================
    # Build function catalogue
    # =====================================================

    def _build_function_table(self):

        functions = {}

        # -------------------------------------------------
        # First: add every project MATLAB file
        #
        # This is important because it means unused
        # functions will also appear in the table.
        # -------------------------------------------------

        for name, filename in self.file_index.items():

            info = self.file_info(filename)

            functions[name] = {

                "Function": name,

                "Depth": -1,

                "Lines": info["lines"],

                "Function type": info["type"],

                "File": filename,

                "Relative path":
                    os.path.relpath(
                        filename,
                        self.project_folder
                    ),

                "Called by": set(),

                "Calls": set(),

                "Python status":
                    "Not used",

                "Priority": "",

                "Tested": "No",

                "Python file": "",

                "Remarks": ""
            }


        # -------------------------------------------------
        # Now add information from the dependency tree
        # -------------------------------------------------

        for edge in self.edges:

            caller = edge["Caller"]
            callee = edge["Callee"]

            # Caller is part of dependency tree
            if caller in functions:

                if functions[caller]["Depth"] == -1:

                    # Caller depth is one less than
                    # the dependency edge depth
                    functions[caller]["Depth"] = (
                        edge["Depth"] - 1
                    )

                functions[caller]["Calls"].add(
                    callee
                )

                functions[caller]["Python status"] = (
                    "Not started"
                )


            # Callee is part of dependency tree
            if callee in functions:

                if functions[callee]["Depth"] == -1:

                    functions[callee]["Depth"] = (
                        edge["Depth"]
                    )

                functions[callee]["Called by"].add(
                    caller
                )

                functions[callee]["Python status"] = (
                    "Not started"
                )


        # -------------------------------------------------
        # Convert to rows
        # -------------------------------------------------

        rows = []

        for name in sorted(functions):

            info = functions[name]

            rows.append(
                {
                    "Function":
                        info["Function"],

                    "Depth":
                        info["Depth"],

                    "Lines":
                        info["Lines"],

                    "Function type":
                        info["Function type"],

                    "File":
                        info["File"],

                    "Relative path":
                        info["Relative path"],

                    "Called by":
                        ", ".join(
                            sorted(info["Called by"])
                        )
                        if info["Called by"]
                        else "-",

                    "Calls":
                        ", ".join(
                            sorted(info["Calls"])
                        )
                        if info["Calls"]
                        else "-",

                    "Python status":
                        info["Python status"],

                    "Priority":
                        info["Priority"],

                    "Tested":
                        info["Tested"],

                    "Python file":
                        info["Python file"],

                    "Remarks":
                        info["Remarks"]
                }
            )

        return pd.DataFrame(rows)


# =========================================================
# Example
# =========================================================

if __name__ == "__main__":
    project_folder = r"C:\Users\jkerssemakers\Dropbox\JK_Art_recent\Continuous\art_code\python\2026_structure_analyzer\collect_code"

    top_function = (
        r"C:\Users\jkerssemakers\Dropbox\JK_Art_recent\Continuous\art_code\python\2026_structure_analyzer\collect_code\A000_RunShell_photoprints.m"
    )


    analyser = MatlabDependencyAnalyzer(
        project_folder
    )

    dependencies, functions = analyser.analyse(
        top_function
    )

    # -----------------------------------------------------
    # Save Excel workbook
    # -----------------------------------------------------

    output_file = "MATLAB_Project_Analysis.xlsx"

    with pd.ExcelWriter(
        output_file,
        engine="openpyxl"
    ) as writer:

        dependencies.to_excel(
            writer,
            sheet_name="Dependencies",
            index=False
        )

        functions.to_excel(
            writer,
            sheet_name="Functions",
            index=False
        )

    print(
        f"Analysis written to: {output_file}"
    )