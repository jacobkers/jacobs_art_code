
from pathlib import Path

def swap_path(inpth=None):
    """
    Swap the machine-dependent part of a path using the local Dropbox
    directory as reference.

    Paths containing 'Dropbox' or 'CD_Data_in' are redirected to the
    corresponding directories on the current machine.

    Parameters
    ----------
    inpth : str or Path, optional
        Original path.

    Returns
    -------
    Path
        Adjusted path.
    """

    if inpth is None:
        inpth = (
            r"D:\jkerssemakers\Dropbox\BN_recent"
            r"\BN_All_14_Matlab_Code\JK_CleanTools"
        )

    inpth = Path(inpth)
    current_path = Path.cwd()

    def patch_path(path, common_dir):
        # Find the local path above Dropbox
        parts = current_path.parts

        try:
            k = next(
                i for i, part in enumerate(parts)
                if part.lower() == "dropbox"
            )
        except StopIteration:
            return path

        upper_path = Path(*parts[:k])

        # Find common directory in input path
        path_parts = path.parts

        try:
            k = next(
                i for i, part in enumerate(path_parts)
                if part.lower() == common_dir.lower()
            )
        except StopIteration:
            return path

        lower_path = Path(*path_parts[k:])

        return upper_path / lower_path

    # Apply both substitutions
    outpth = patch_path(inpth, "Dropbox")
    outpth = patch_path(outpth, "CD_Data_in")

    return outpth
