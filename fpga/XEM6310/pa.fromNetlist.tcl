
# PlanAhead Launch Script for Post-Synthesis floorplanning, created by Project Navigator

create_project -name XEM6310 -dir "/home/felipe/Desktop/fpgaNew/XEM6310/planAhead_run_1" -part xc6slx150fgg484-2
set_property design_mode GateLvl [get_property srcset [current_run -impl]]
set_property edif_top_file "/home/felipe/Desktop/fpgaNew/XEM6310/main.ngc" [ get_property srcset [ current_run ] ]
add_files -norecurse { {/home/felipe/Desktop/fpgaNew/XEM6310} {../src/XEM6310/ok/Imp} }
set_property target_constrs_file "/home/felipe/Desktop/fpgaNew/src/XEM6310/main.ucf" [current_fileset -constrset]
add_files [list {/home/felipe/Desktop/fpgaNew/src/XEM6310/main.ucf}] -fileset [get_property constrset [current_run]]
link_design
