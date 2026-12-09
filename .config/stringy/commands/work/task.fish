if command -q task
    function trox --description "Add a StackRox Taskwarrior task"
        task add project:work.stackrox $argv
    end

    function tcollector --description "Add a collector Taskwarrior task"
        task add project:work.collector $argv
    end

    function tfact --description "Add a FACT Taskwarrior task"
        task add project:work.fact $argv
    end

    function thandbook --description "Add a handbook Taskwarrior task"
        task add project:work.handbook $argv
    end
end
