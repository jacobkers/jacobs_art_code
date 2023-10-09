function plot_rectangle(x_R, x_L, y_T, y_B)
Lw=1;
plot([x_L x_L],[y_B y_T], 'k-','LineWidth', Lw);
plot([x_L x_R],[y_T y_T], 'k-','LineWidth', Lw);
plot([x_R x_R],[y_B y_T], 'k-', 'LineWidth', Lw);
plot([x_R x_L],[y_B y_B], 'k-', 'LineWidth', Lw);