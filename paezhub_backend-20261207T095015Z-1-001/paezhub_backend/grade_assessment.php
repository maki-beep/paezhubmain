<?php

function gradeAssessmentAnswers(array $questions, string $scoring, $uniformPoints, array $essayScores = []): array
{
    if (!$questions) {
        throw new InvalidArgumentException('This assessment has no questions.');
    }

    $score = 0;
    $total = 0;
    $correctCount = 0;
    $pending = false;

    foreach ($questions as $question) {
        $points = $scoring === 'uniform'
            ? (int) $uniformPoints
            : (int) $question['points'];

        $total += $points;

        if ($question['question_type'] === 'essay') {
            $earned = $essayScores[$question['id']] ?? null;
            if ($earned === null) {
                $pending = true;
            } else {
                $score += (int) $earned;
                $correctCount += (int) ((int) $earned === $points);
            }
            continue;
        }

        $correct = json_decode($question['correct_answer'], true);
        $response = $question['response'] === null
            ? null
            : json_decode($question['response'], true);

        $isCorrect = false;

        if ($question['question_type'] === 'multiple') {
            if (is_array($correct) && is_array($response)) {
                $correctValues = $correct;
                $responseValues = $response;
                sort($correctValues);
                sort($responseValues);
                $isCorrect = $correctValues === $responseValues;
            }
        } elseif ($question['question_type'] === 'text') {
            if (is_string($correct) && is_string($response)) {
                $isCorrect =
                    mb_strtolower(trim($correct), 'UTF-8') ===
                    mb_strtolower(trim($response), 'UTF-8');
            }
        } elseif (is_string($correct) && is_string($response)) {
            $isCorrect = $correct === $response;
        }

        if ($isCorrect) {
            $score += $points;
            $correctCount++;
        }
    }

    return [
        'score' => $pending ? null : $score,
        'total' => $total,
        'correct_count' => $pending ? null : $correctCount,
    ];
}
function assessmentEssayScores(PDO $db, string $attemptId): array
{
    $query = $db->prepare('SELECT question_id, points FROM assessment_essay_scores WHERE attempt_id = ?');
    $query->execute([$attemptId]);
    return array_column($query->fetchAll(), 'points', 'question_id');
}
