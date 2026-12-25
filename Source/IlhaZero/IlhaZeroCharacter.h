#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Character.h"
#include "IlhaZeroCharacter.generated.h"

class UCameraComponent;
class USpringArmComponent;

UCLASS()
class ILHAZERO_API AIlhaZeroCharacter : public ACharacter
{
    GENERATED_BODY()

public:
    AIlhaZeroCharacter();

protected:
    virtual void BeginPlay() override;
    virtual void SetupPlayerInputComponent(class UInputComponent* PlayerInputComponent) override;

    void MoveForward(float Value);
    void MoveRight(float Value);
    void Turn(float Value);
    void LookUp(float Value);
    void StartSprint();
    void StopSprint();

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category="Camera")
    TObjectPtr<USpringArmComponent> CameraBoom;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category="Camera")
    TObjectPtr<UCameraComponent> FollowCamera;

    UPROPERTY(EditDefaultsOnly, Category="Movement")
    float WalkSpeed = 420.0f;

    UPROPERTY(EditDefaultsOnly, Category="Movement")
    float SprintSpeed = 620.0f;
};
