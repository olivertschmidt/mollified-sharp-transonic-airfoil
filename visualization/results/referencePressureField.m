function p_field = referencePressureField(model, reference)
    if reference.dataset == "testing"
        p_field = testingPressureField(model, reference.index);
    else
        p_field = trainingPressureField(model, reference.index);
    end
end
