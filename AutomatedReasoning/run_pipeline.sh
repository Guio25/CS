 #!/bin/bash
count=1
gcc instances_generator.c 
./a.out	

    for file in ASPinstance*.txt; do
        if [ -f "$file" ]; then
              cat $file portTavern.lp > provaASP$count.lp 
              clingo provaASP$count.lp 0 --time-limit 300 > result$count.txt
              rm provaASP$count.lp
              mkdir inst$count
              mv $file result$count.txt inst$count
              count=$((count+1))
        else
            echo "File not found with name $file"
        fi
    done

countBis=1

for file in MZNinstance*.txt; do
    if [ -f "$file" ]; then 
       cat $file assign.mzn >provaMZN$countBis.mzn
       mv $file provaMZN$countBis.mzn inst$countBis
       countBis=$((countBis+1))
    else
            echo "File not found with name $file"
        fi
   done
